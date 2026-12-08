my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $r = \$s; (my $t = $$r) =~ tr/a-z/A-Z/; print "$s $t\n";
