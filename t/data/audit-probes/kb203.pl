my %h; $h{1.0} = 'a'; $h{"1.0"} = 'b'; $h{01} = 'c'; print join(',', map { "$_=$h{$_}" } sort keys %h), "\n";
