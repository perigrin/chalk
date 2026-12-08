my $s = $ENV{CHALK_NO_SUCH} // "abc"; my $r = \$s; my $t; ($t = $s) =~ s/b/B/; print "$s $t\n";
