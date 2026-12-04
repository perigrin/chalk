my $o1 = bless {}, "P"; my $o2 = bless {}, "P"; my $o3 = $o1; print $o1 == $o3 ? "same" : "diff", $o1 == $o2 ? "same" : "diff", $o1 != $o2 ? "ne" : "eq", "\n";
