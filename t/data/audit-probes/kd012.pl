my $c = $ENV{CHALK_NO_SUCH} // 'ab'; my $f = sub { for (my $x = $c) { s/a/A/; return "$x $c" } }; print $f->(), "\n";
