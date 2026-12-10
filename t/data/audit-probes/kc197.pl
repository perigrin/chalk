my $y = $ENV{CHALK_NO_SUCH} // 'ab'; my $f = sub { $y }; (my $x = $y) .= 'z'; print "$x $y ", $f->(), "\n";
