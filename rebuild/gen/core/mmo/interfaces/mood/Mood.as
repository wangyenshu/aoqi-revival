// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.mood
{
   import mmo.region.Translator;
   
   public class Mood
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _description:String;
      
      public function Mood(param1:int, param2:String, param3:String)
      {
         super();
         this._id = param1;
         this._name = param2;
         this._description = param3;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return Translator.translate(this._name);
      }
      
      public function get description() : String
      {
         return Translator.translate(this._description);
      }
   }
}

