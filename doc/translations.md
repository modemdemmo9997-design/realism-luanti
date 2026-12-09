Note about good practices for translations:

We have switched from .tr to .po files (gettext standard)

<h3>Some docs/links </h3>
Here are some links about it, on how it works and good practices :

From Luanti: 
- [Instructions for mods and games](https://docs.luanti.org/for-creators/translation/mods-and-games/)
- [Weblate](https://docs.luanti.org/for-creators/translation/weblate/)

From GNU gettext:
- [GNU gettext official documentation](https://www.gnu.org/software/gettext/manual/html_node/index.html#SEC_Contents)

- And especially [How to prepare strings in code](https://www.gnu.org/software/gettext/manual/html_node/Preparing-Strings.html)

<h3>Update after commits using dedicated script </h3>

After each commit push where you may have touched a translated string, please run the [update_pot_and_po.sh](https://codeberg.org/Mantar/Exile/src/branch/master/update_pot_and_po.sh) script available in main folder.    
It will update .pot and .po accordingly.    
Then check manually the updates if needed.

That script will update translations string from code, looking for following functions:

- S or FS or NS(string, ...)
- PS(string, number, ...)
- SC or NSC(context, string, ...)

**WARNING:** HEALTH.S won't count as S and won't be seen.

**Please add your new function to the script if you add one.**

<h3>Specific warnings </h3>

**WARNING:** only explicit strings will be seen.
- `S("thing")` will be detected as "thing"
- `S(variable)` will be seen as empty string
- `S(variable.." thing")` will be seen as " thing" only!
Instead of the latter, do `S("@1 thing", variable)`

**WARNING:**   
Color escape sequences can do weird things, avoid putting them in translation functions.
Ex: 
```lua
color = core.get_color_escape_sequence(our_color)
text = S(@1 string\n string2, color)
```
will launch an error because of the combination of `get_color_escape_sequence` and `\n`.

`color .. S(string\n string2) ` could be used instead

**Don't use fancy English caps**

Like `"Cooked Fish Meat"`    
They don't exist in other langages, and then it can be confusing for the translator if this is a real cap (start of sentence) or not.
Especially since description can be reused in sentences like   
`"You need a Cooked Fish Meat"`

**Please don't do fancy "English only concatenation" like**    

```lua
S("Burnt") .. S("Fish") .. S("Meat")
```
As it will probably not work in other languages.

```lua
S(@1 @2 @3, "Burnt", "Fish", "Meat")
```
would be better, but still not that great, since we may need different words for "Fish" depending on the situation.

**In the same idea:**  
Be careful that `"Clay block"` and `"Clay Water Pot"` may not use the same word for "Clay" in every languages.    
So reusing the block's desciption to spare translations may fail and is not a good optimization if we want to have good translations.    
Context let us have different translations for "Clay" depending on the mod.    
We can also add more precise context using SC() functions.

Also, with the last example, translators will see `"@1 @2 @3"` as string to translate, which is very confusing.   
That leads us to the next point:

<h3>Use "TR:" to add comments for translators </h3>

Adding a comment starting with `TR:` before the next translation function will have it displayed to the translators.

Ex:
```lua 
-- TR: @1 is the description of the bag
-- Ex: "Empty Woven Bag"
def._empty_name = S("Empty @1", def.description)
```

This will display every comment between `TR:` and the `S()` function to the translator.     
(This structure is not that good because "Empty" translation will depend on @1,
but well, this is for the example.... and better with comment than without!)

So the translator will see
```
TR: @1 is the description of the bag
Ex: "Empty Woven Bag"
```
as comment for the string `"Empty @1"`

**The idea is that translators shouldn't ever need to check the code to understand what it is about and translate properly.**

If the string is present at multiple places and commented everywhere, then comments will all be displayed to the translator.

Ex:
```
TR: @1 is the description of the bag
Ex: "Empty Woven Bag"
TR: @1 is the description of the pot
Ex: "Empty Clay Pot"
```
for the same string `"Empty @1"`

<h3>POedit editing</h3>

.pot and .po files can be opened in any text editor, or in a dedicated gettext editor like POedit.

POedit is able to also pull from code to .pot, and from .pot to .po files

We chose to not pre-set POedit in the headers:   
Please use the script instead of POedit to update .pot files, Use POedit **only** for .po files.      
If you really wanted to modify .pot files in POedit in your dev process, please run the script afterwars.    
If you need to add more extractions functions, then it should be added to the script itself.

You can set your name and email as translator info:    
**If you do so, be aware that it will be saved in the code and published!**
