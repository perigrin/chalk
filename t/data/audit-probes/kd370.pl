my $c = $ENV{CHALK_NO_SUCH} // 'ab'; my $f = sub { for my $e (my $x = $c) { $e .= 'z'; print "$x " } }; $f->(); print "$c\n";
