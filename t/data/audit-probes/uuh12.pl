use v5.38; sub f($x ||= []) { ref $x } say f(0), f(undef), f({});
