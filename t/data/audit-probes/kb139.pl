sub f { return $_[0] || 'dflt' } my @r = f(0); my @s = f('v'); print "@r @s\n";
