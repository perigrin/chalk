my $c = 'ab'; my $f = sub { for my $e ($c) { $e .= 'z'; print "$c " } }; $f->(); print "$c\n";
