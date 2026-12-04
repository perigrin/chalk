use v5.38; BEGIN { package Q; my $v = "b"; sub v { $v } } say Q::v();
