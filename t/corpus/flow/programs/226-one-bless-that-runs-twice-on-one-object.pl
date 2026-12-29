# one bless that runs twice on one object
use v5.44;
package Dog { sub kind { return [] } }
package Cat { sub kind { return {} } }
my $o = {};
my $dog;
for my $c (qw(Dog Cat)) { bless $o, $c; $dog = $o if ref $o eq 'Dog' }
my $kind = $dog->kind;
#~ $kind  ArrayRef | HashRef
