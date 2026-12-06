sub f1 { 1 } my $o = bless [], "main"; print \&f1 == $o->can("f1") ? "same" : "diff", "\n";
