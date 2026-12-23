// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.proficient
{
   import mmo.region.Translator;
   
   public class ProficientLevel
   {
      
      private var _plevel:int;
      
      private var _picon:int;
      
      private var _pdesc:String;
      
      public function ProficientLevel(param1:XML)
      {
         super();
         this._plevel = int(param1.@pLevel);
         this._picon = int(param1.@pIcon);
         this._pdesc = param1.@pDesc;
      }
      
      public function get plevel() : int
      {
         return this._plevel;
      }
      
      public function get picon() : int
      {
         return this._picon;
      }
      
      public function get pdesc() : String
      {
         return Translator.translate(this._pdesc);
      }
   }
}

