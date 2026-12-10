my $c = $ENV{CHALK_NO_SUCH} // 'ab'; my $f = sub { (my $x = $c) =~ s/a/A/; "$x $c" }; print $f->(), "\n";
