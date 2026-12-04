use v5.38; package O { sub new { bless {}, shift } sub m($self, $v //= "dv") { $v } } say O->new->m, O->new->m(undef), O->new->m("x");
