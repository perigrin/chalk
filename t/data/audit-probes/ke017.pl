my $c = 'ab'; my $f = sub { for my $e ($c) { $c .= 'y'; print "$e " } }; $f->(); print "$c\n";
