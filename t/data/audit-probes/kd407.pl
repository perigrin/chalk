our $Y = 'o'; my %h = (k => 'ab'); sub g { for my $e (local $Y = $h{k}) { $e .= 'z'; print "$Y\n" } } g();
