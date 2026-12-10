use feature 'state'; my %h = (k => 'ab'); sub f { state $x; ($x = $h{k}) .= 'z'; $x } print f(), f(), " $h{k}\n";
