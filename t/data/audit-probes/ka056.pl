my %o = (b => 0); my $v = $o{a} // $o{b} // 9; my $w = $o{c} // $o{d} // 9; print "$v $w\n";
