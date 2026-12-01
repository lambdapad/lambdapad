import Lambdapad

blog do
  pages "index" do
    set from: "pages/hello.md"
    set template: "hemingway/singular.php"
    set format: :wordpress
    set uri: "/"
    set var_name: "page"
  end
end
