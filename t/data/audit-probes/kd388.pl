my $x; my $f = sub { $x }; my $r = ($x = $ENV{CHALK_NO_SUCH} // 'cd') =~ s/c/C/r; print "$r ", $f->(), "\n";
