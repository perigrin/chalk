use v5.38; sub f($x //= 5) { $x } my %h; say f($h{nope}); my @a; say f($a[3]); say f(scalar(() = ()));
