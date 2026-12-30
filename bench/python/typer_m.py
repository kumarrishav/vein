import typer
app = typer.Typer(help="Greets people")
@app.command()
def greet(name: str = typer.Argument("you", help="Who"), loud: bool = typer.Option(False, "--loud", "-l", help="Shout")):
    t = f"Hello, {name}!"; print(t.upper() if loud else t)
@app.command()
def list(): print("Hello English")
app()
