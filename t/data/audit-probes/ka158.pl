my $s = $ENV{CHALK_NO_SUCH} // "hello"; my $r = \$s; (my $t = $s) =~ tr/a-z/A-Z/; print "$s $t\n";
