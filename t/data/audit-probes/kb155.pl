my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $r = \$s; (my $t = $s) =~ tr/l//d; print "$s $t\n";
