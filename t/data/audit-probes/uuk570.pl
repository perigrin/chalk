our $x = 1; my @o; for my $e (local($x)) { $x = 9; push @o, $e // "u" } print "@o\n";
