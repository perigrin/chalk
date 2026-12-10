our $G; my $r = ($G = $ENV{CHALK_NO_SUCH} // 'cd') =~ s/c/C/r; print "$r $G\n";
