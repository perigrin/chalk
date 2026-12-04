my $n = "x"; our $x = 5; { no strict 'refs'; print $$n, ${"x"}, @{"y"} + 0, "\n"; }
