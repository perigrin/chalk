my $c = 'ab'; my $f = sub { for ($c) { s/b/B/; print "$c " } }; $f->(); $f->(); print "$c\n";
