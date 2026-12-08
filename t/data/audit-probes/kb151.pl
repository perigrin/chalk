my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $r = \$s; (my $t = $s) =~ s/l/L/g; print "$s $t\n";
