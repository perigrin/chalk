our %h = (a=>1,b=>2); sub f { delete local $h{a}; join(",", sort keys %h) } print f(), ";", join(",", sort keys %h), "\n";
