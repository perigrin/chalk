my $x; my $f = sub { $x }; for my $e ($x = $ENV{CHALK_NO_SUCH} // 'ab') { $e .= 'z' } print $f->(), "\n";
