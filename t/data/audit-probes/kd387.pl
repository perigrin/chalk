my %h; my $r = ($h{x} = $ENV{CHALK_NO_SUCH} // 'cd') =~ s/c/C/r; print "$r $h{x}\n";
