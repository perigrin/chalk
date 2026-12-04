my $x = [1, 2]; sub g { "@_" } print g(scalar(reverse("ab", "c"))), g(scalar(@$x) . ""), g(0 + @$x), "\n";
