my %h = (k => 'ab'); sub f { my @c = @_; $c[0] .= 'z'; $c[0] } print f($h{k}), " $h{k}\n";
