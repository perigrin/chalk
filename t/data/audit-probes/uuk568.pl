our $x = 1; my @l = map { $_ // "u" } local($x), do { $x = 9; "d" }; print join(",", @l), "\n";
