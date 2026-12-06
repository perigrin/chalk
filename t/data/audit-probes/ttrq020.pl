our $v = "glob"; my $n = "v"; { no strict "refs"; print ${$n}, ${"main::$n"}, "\n" }
