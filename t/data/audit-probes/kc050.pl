my $s = $ENV{CHALK_NO_SUCH} // 'aXbXc'; my @p; while ($s =~ /X/g) { push @p, pos($s) } my $t = $s; pos($t) = 1; $t =~ /\G(.)/g; print "@p $1\n";
