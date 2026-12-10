my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; my @o = map { s/b/B/; $_ } (my $t = $s); print "$s $t @o\n";
