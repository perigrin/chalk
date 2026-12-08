my $s = $ENV{CHALK_NO_SUCH} // 'Az'; my $r = \$s; (my $t = $s)++; print "$s $t\n";
