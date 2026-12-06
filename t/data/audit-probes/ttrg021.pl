sub mk { my $v = shift; sub { $v } } my $a = mk(1); my $b = $a; print $a == $b ? "same" : "diff", "\n";
