//! Runs a program's `main` on the Rust crate `qcvm`, for `bqbench vm` to time.
//!
//! The crate is a library, and leaves entities and builtins to the program that uses it. This has the
//! least that the samples need: the four builtins that `../play.blood` declares, with gmqcc's numbers.
//! Entities are kept as in the crate's own benchmark.

use std::{
    any::Any,
    env, fs,
    io::{Cursor, Write},
    num::{NonZeroU32, NonZeroU64},
    process::ExitCode,
    sync::{Arc, LazyLock},
};

use qcvm::{
    Backend, BuiltinDef, EntityRef, EntityTypeDef, QUAKE_PARAMS, QcString, QcVm, Signature, Type,
    Value, VmOptions, anyhow,
    userdata::{AddrError, ErasedContext, ErasedFunction, FnCall, QcType},
};

#[derive(Debug, PartialEq, Clone, Copy)]
enum Builtin {
    Print,
    Ftos,
    Spawn,
    Floor,
}

impl QcType for Builtin {
    fn type_(&self) -> Type {
        Type::Function
    }

    fn is_null(&self) -> bool {
        false
    }
}

impl ErasedFunction for Builtin {
    fn dyn_signature(&self) -> anyhow::Result<&Signature> {
        static NOTHING: LazyLock<Signature> = LazyLock::new(|| Signature::fixed([]));
        static FLOAT: LazyLock<Signature> = LazyLock::new(|| Signature::fixed([Type::Float]));
        static STRING: LazyLock<Signature> = LazyLock::new(|| Signature::fixed([Type::String]));
        Ok(match self {
            Self::Print => &STRING,
            Self::Ftos | Self::Floor => &FLOAT,
            Self::Spawn => &NOTHING,
        })
    }

    fn dyn_call(&self, mut call: FnCall<'_>) -> anyhow::Result<Value> {
        let args = call.args();
        Ok(match self {
            Self::Print => {
                std::io::stdout().write_all(args.string_bytes(0)?.unwrap_or_default())?;
                Value::Void
            }
            Self::Ftos => Value::String(QcString::new(&ftos(args.float(0)?))),
            Self::Floor => Value::Float(args.float(0)?.floor()),
            Self::Spawn => {
                let host = call.context_mut().dyn_as_any_mut();
                let host = host.and_then(|host| host.downcast_mut::<Host>());
                Value::Entity(host.expect("the only context is a Host").spawn())
            }
        })
    }
}

/// As Quake writes numbers. For the samples' answers, gmqcc's VM writes the same.
fn ftos(x: f32) -> String {
    if x == x.trunc() {
        format!("{x:.0}")
    } else {
        format!("{x:5.1}")
    }
}

/// What the VM leaves to the program that uses it. The VM keeps the globals itself.
struct Host {
    /// The fields of each entity, by offset. The first entity is the world.
    entities: Vec<Vec<Value>>,
    fields: usize,
}

type Access<T> = Result<T, AddrError<anyhow::Error>>;

impl Host {
    fn new(vm: &QcVm) -> Self {
        // A field may be a vector, which takes three places.
        let ends = vm
            .field_defs()
            .iter()
            .map(|def| usize::from(def.offset) + 3);
        let fields = ends.max().unwrap_or(0);
        Self {
            entities: vec![vec![Value::Void; fields]],
            fields,
        }
    }

    fn spawn(&mut self) -> EntityRef {
        self.entities.push(vec![Value::Void; self.fields]);
        NonZeroU64::new(self.entities.len() as u64 - 1)
    }
}

/// The world has no number.
fn index(entity: EntityRef) -> usize {
    entity.map_or(0, |n| n.get() as usize)
}

impl ErasedContext for Host {
    fn dyn_builtin(&self, def: &BuiltinDef) -> anyhow::Result<Arc<dyn ErasedFunction>> {
        Ok(Arc::new(match def.builtin_number() {
            Some(1) => Builtin::Print,
            Some(2) => Builtin::Ftos,
            Some(3) => Builtin::Spawn,
            Some(14) => Builtin::Floor,
            _ => anyhow::bail!("no builtin for {}", def.name),
        }))
    }

    fn dyn_as_any_mut(&mut self) -> Option<&mut dyn Any> {
        Some(self)
    }

    fn dyn_entity_get(
        &self,
        entity: EntityRef,
        field: u16,
        ty: Type,
        _: &EntityTypeDef,
    ) -> Access<Value> {
        let fields = &self.entities[index(entity)][usize::from(field)..];
        Ok(match ty {
            Type::Vector => {
                let part = |i: usize| f32::try_from(fields[i].clone().or_zero(Type::Float));
                Value::Vector([part(0)?, part(1)?, part(2)?].into())
            }
            _ => fields[0].clone(),
        })
    }

    fn dyn_entity_set(
        &mut self,
        entity: EntityRef,
        field: u16,
        value: Value,
        _: &EntityTypeDef,
    ) -> Access<()> {
        let fields = &mut self.entities[index(entity)][usize::from(field)..];
        match value {
            Value::Vector(v) => {
                for (place, part) in fields.iter_mut().zip(v.to_array()) {
                    *place = Value::Float(part);
                }
            }
            value => fields[0] = value,
        }
        Ok(())
    }

    fn dyn_global(&self, _: u16, _: Type) -> Access<Value> {
        Err(AddrError::OutOfRange)
    }

    fn dyn_set_global(&mut self, _: u16, _: Value) -> Access<()> {
        Err(AddrError::OutOfRange)
    }

    fn dyn_global_type(&self, _: u16) -> Option<Type> {
        None
    }
}

fn run(file: &str, backend: Backend) -> anyhow::Result<()> {
    let options = VmOptions {
        backend,
        // The samples run for longer than the 100,000 instructions that it allows by default.
        max_statements: NonZeroU32::MAX,
        cache_builtins: true,
        ..VmOptions::default()
    };
    let vm = QcVm::load_with_options(Cursor::new(fs::read(file)?), &QUAKE_PARAMS, options)?;
    vm.run(&mut Host::new(&vm), QcString::new("main"), ())?;
    Ok(())
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    let result = match args[..] {
        [file] => run(file, Backend::Interpreter),
        ["--jit", file] => run(file, Backend::Jit),
        _ => {
            eprintln!("usage: rust-qcvm [--jit] FILE");
            return ExitCode::from(2);
        }
    };
    if let Err(error) = result {
        eprintln!("rust-qcvm: {error:#}");
        return ExitCode::FAILURE;
    }
    ExitCode::SUCCESS
}
