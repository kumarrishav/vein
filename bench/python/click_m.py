import click
@click.group()
def app(): "Greets people"
@app.command()
@click.argument("name", default="you")
@click.option("--loud", "-l", is_flag=True, help="Shout")
def greet(name, loud): t = f"Hello, {name}!"; click.echo(t.upper() if loud else t)
@app.command("list")
def list_(): click.echo("Hello English")
app()
