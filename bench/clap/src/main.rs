use clap::{Parser, Subcommand};
/// Greets people
#[derive(Parser)] #[command(version)] struct A { #[command(subcommand)] c: C }
#[derive(Subcommand)] enum C {
    /// Say hello
    Greet { /** Who */ #[arg(default_value = "you")] name: String, /** Shout */ #[arg(short, long)] loud: bool },
    /// List
    List,
}
fn main() { match A::parse().c { C::Greet { name, loud } => { let t = format!("Hello, {name}!"); println!("{}", if loud { t.to_uppercase() } else { t }) }, C::List => println!("Hello English") } }
