my %h; $h{x} = [ @{ $h{x} // [] }, 1 ] for 1 .. 3; print scalar @{ $h{x} }, "\n";
