# an object whose text is a reference
use v5.44;
package Name { use overload '""' => sub ($self, @) { return [] } }
my $name = bless {}, 'Name';
my $given = Name->can('(""')->($name);
#! $given  Str
my $text = "$name";
#: $text  Str
