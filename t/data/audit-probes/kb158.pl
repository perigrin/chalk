my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $r = \$s; my $t = $s =~ s/l/L/gr; my $u = $s =~ tr/a-z/A-Z/r; print "$s $t $u\n";
