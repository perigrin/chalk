our %H = (a => 1, b => 2); sub show { join ',', map { $H{$_} } sort keys %H } { local @H{qw(a b)} = (8, 9); print show(), "\n" } print show(), "\n";
