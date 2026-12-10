my $s = 'ab'; my $r = ($s = $ENV{CHALK_NO_SUCH} // 'cd') =~ s/c/C/r; print "$r $s\n";
