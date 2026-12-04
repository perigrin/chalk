our $v = "g"; sub show { $v } sub outer { local $v = "l"; inner() } sub inner { show() . do { local $v = "i"; show() } . show() } print outer(), show(), "\n";
