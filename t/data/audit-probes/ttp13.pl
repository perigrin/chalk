our $x = 1; my $f = sub { join ",", map { $_ // "u" } @_ }; print $f->(local($x), $x = 9), "$x\n";
