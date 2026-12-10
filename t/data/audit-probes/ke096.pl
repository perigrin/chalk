my $x = 'ab'; my $y = 'cd'; for my $e ($x, $y) { $e =~ tr/a-z/A-Z/; print "$x$y " } print "$x$y\n";
