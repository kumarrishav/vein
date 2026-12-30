package main
import ("fmt"; "os"; "strings"; "github.com/spf13/cobra")
func main() {
	r := &cobra.Command{Use: "greeter", Short: "Greets people", Version: "0.1.0"}
	var loud bool
	g := &cobra.Command{Use: "greet [name]", Short: "Say hello", Args: cobra.MaximumNArgs(1), Run: func(c *cobra.Command, a []string) {
		n := "you"; if len(a) > 0 { n = a[0] }
		t := "Hello, " + n + "!"; if loud { t = strings.ToUpper(t) }
		fmt.Println(t) }}
	g.Flags().BoolVarP(&loud, "loud", "l", false, "Shout")
	r.AddCommand(g, &cobra.Command{Use: "list", Short: "List", Run: func(c *cobra.Command, a []string) { fmt.Println("Hello English") }})
	if r.Execute() != nil { os.Exit(1) }
}
