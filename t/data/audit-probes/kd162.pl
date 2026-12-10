our %h = (k => 'o'); sub f { print "$h{k}\n" } sub g { local $h{k} = 'L'; f() } g(); f();
