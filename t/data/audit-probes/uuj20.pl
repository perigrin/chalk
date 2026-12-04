use v5.38; say Q::v() // "undef"; package Q { my $v = "set"; sub v { $v } } say Q::v();
