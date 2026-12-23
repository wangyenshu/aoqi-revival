// REVIVAL: the live client's text translator (mmo.region.Translator, in the 2026 loader), which the
// later library classes call on every text. The 2014 client showed its Chinese as it is: every
// function gives its text back unchanged.
package mmo.region
{
   public class Translator
   {
      public function Translator()
      {
         super();
      }

      public static function translate(text:String, keep:Boolean = false) : String
      {
         return text;
      }

      public static function translateArray(list:Array) : Array
      {
         return list;
      }

      public static function translateObject(obj:Object) : Object
      {
         return obj;
      }

      public static function mask(text:String) : String
      {
         return text;
      }

      /** text with each {key} replaced by values[key]. */
      public static function replaceAll(text:String, values:Object) : String
      {
         if(text == null || values == null)
         {
            return text;
         }
         for(var k:String in values)
         {
            text = text.split("{" + k + "}").join(String(values[k]));
         }
         return text;
      }

      public static function getMaterialDesc(type:int, id:int) : String
      {
         return "";
      }

      translator_internal static function traditionalized(text:String) : String
      {
         return text;
      }

      translator_internal static function simplized(text:String) : String
      {
         return text;
      }
   }
}
