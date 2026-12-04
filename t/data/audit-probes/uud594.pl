our $x = 1; my $s = join ",", map { $_ // "u" } local($x), do { $x = 9; "d" }; print "$s\n";
