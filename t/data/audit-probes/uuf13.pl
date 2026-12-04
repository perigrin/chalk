use v5.38; use experimental 'class'; class P { field $x :param(name) = "anon"; method greet { "hi $x" } } say P->new(name => "bob")->greet; say P->new->greet;
