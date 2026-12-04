sub mk { my $v = shift; sub { $v } } my $a = mk(1); my $b = mk(1); my $c = \&mk; print $a == $b ? "same" : "diff", $c == \&mk ? "same" : "diff", defined &$c ? "def" : "undef", ref($c), "\n";
