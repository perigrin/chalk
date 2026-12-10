my $c = $ENV{CHALK_NO_SUCH} // 'ab'; my $f = sub { (my $x = $c) =~ tr/a/A/; ++(my $y = $c); "$x $y $c" }; print $f->(), "\n";
