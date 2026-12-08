my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $r = \$s; my $t = $s; chop $t; print "$s $t\n";
