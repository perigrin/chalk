sub caesar { my ($s, $k) = @_; join "", map { /[a-z]/ ? chr((ord($_) - 97 + $k) % 26 + 97) : $_ } split //, $s } print caesar("hello, world", 3), " ", caesar(caesar("abc xyz", 5), 21), "\n";
