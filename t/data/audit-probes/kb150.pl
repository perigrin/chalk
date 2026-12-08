my %o = (k => 0); my $v = $o{k} || $o{missing} || 'none'; my $w = $o{k} // 'none'; print "$v $w\n";
