use v5.38; sub f($x //= {}) { $x->{a} //= 3; $x->{a} } say f(undef), f({a => 4}), f();
