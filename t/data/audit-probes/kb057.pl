my $d = $ENV{CHALK_NO_SUCH} // 0; my $o = { n => 1 }; eval { $o->{n}++; $o->{q} = $o->{n} / $d; }; print join(',', map { "$_=$o->{$_}" } sort keys %$o), "\n";
