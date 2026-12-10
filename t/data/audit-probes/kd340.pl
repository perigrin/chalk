my $x; my $f = sub { $x }; sub g { 1 } ($x = $ENV{CHALK_NO_SUCH} // 'ab') =~ s/a/A/; chop($x = 'cd'); print $f->(), "\n";
