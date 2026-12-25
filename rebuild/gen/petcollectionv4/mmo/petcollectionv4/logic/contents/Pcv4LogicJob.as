// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.logic.contents
{
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class Pcv4LogicJob extends Pcv4LogicBase
   {
      
      private var _jobs:Array;
      
      public function Pcv4LogicJob(param1:String)
      {
         var params:String = param1;
         super(params);
         this._jobs = params.split("|").map(function(param1:String, ... rest):int
         {
            return parseInt(param1);
         });
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         var pddi:PetDictionaryDataItem = param1;
         return this._jobs.some(function(param1:int, ... rest):Boolean
         {
            return pddi.hasJob(param1);
         });
      }
   }
}

