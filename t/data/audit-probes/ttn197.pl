my @s = map { sub { 1 } } 1..2; my @t = map { my $n = $_; sub { $n } } 1..2; print $s[0] == $s[1] ? "same" : "diff", $t[0] == $t[1] ? "same" : "diff", "\n";
