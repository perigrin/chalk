sub real { 1 } my $n = "nope"; my $r = "real"; { no strict "refs"; print defined &$n ? "d" : "u", defined &$r ? "d" : "u", exists &$n ? "e" : "n", "\n" }
