my $b = { s => { a => 1 } }; sub f { local $b->{s} = { ( $b->{s} // {} )->%* }; $b->{s}{a} = 9; $b->{s}{a} } print f(), " $b->{s}{a}\n";
