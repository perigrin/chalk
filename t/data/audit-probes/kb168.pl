my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; my @o; for (1 .. 2) { (my $t = $s) =~ tr/a-z/A-Z/; push @o, $t } print "$s @o\n";
