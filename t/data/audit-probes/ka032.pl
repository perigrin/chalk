our %TIED; sub mark { $TIED{$_[0]} = 1 } sub is { $TIED{$_[0]} ? "t" : "f" } mark("a"); print is("a"), is("b"), scalar(%TIED) ? "y" : "n", "\n";
