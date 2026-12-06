my $n = "nope"; print defined &{"nope"} ? "d" : "u", defined &nope ? "d" : "u", main->can($n) ? "c" : "n", "\n";
