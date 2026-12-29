# a method that no class has
use v5.44;
package Dog { sub new { return bless {}, 'Dog' } sub bark { return 1 } }
Dog->new->brak;    # certain: Can't locate object method "brak"
