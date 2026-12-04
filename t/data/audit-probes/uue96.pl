my %h = (a=>1,b=>2); print exists $h{a} ? 1 : 0, exists $h{z} ? 1 : 0, defined $h{z} ? 1 : 0, exists $h{z} ? 1 : 0, delete($h{a}), exists $h{a} ? 1 : 0, scalar(keys %h), delete($h{zz}) // "u", "\n";
