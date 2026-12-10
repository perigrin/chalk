my $x; my $f = sub { $x }; ($x = $ENV{CHALK_NO_SUCH} // 'ab') =~ s/a/A/; print $f->(), "\n";
