// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class EntryChecker extends BehalfCheckerWithLogic
   {
      
      private var _name:String;
      
      private var _matches:Array;
      
      public function EntryChecker(param1:String)
      {
         super();
         this.init(param1);
      }
      
      override public function get name() : String
      {
         return this._name;
      }
      
      private function init(param1:String) : void
      {
         var input:String = param1;
         if(input.indexOf(":") != -1)
         {
            this._name = input.split(":")[0];
            this._matches = input.split(":")[1].split("#").map(function(param1:String, ... rest):String
            {
               return param1;
            });
         }
         else
         {
            this._name = input;
            this._matches = [input];
         }
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         var item:PetDictionaryDataItem = param1;
         return this._matches.some(function(param1:String, ... rest):Boolean
         {
            return item.findSkillEntry(param1);
         });
      }
   }
}

