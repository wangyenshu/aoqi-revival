// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import com.fairygui.GComponent;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetJob;
   import mmo.petcollectionv4.other.Pcv4Util;
   
   public class JobChecker extends BehalfChecker
   {
      
      private var _jobs:Array;
      
      public function JobChecker(param1:String)
      {
         super();
         this.convertJobs(param1);
      }
      
      private function convertJobs(param1:String) : void
      {
         var str:String = param1;
         this._jobs = str.split("#").map(function(param1:String, ... rest):Array
         {
            var multiOr:String = param1;
            var _:Array = rest;
            return multiOr.split("|").map(function(param1:String, ... rest):int
            {
               return parseInt(param1);
            });
         });
      }
      
      override public function get name() : String
      {
         return PetJob.getJobName(this.primeJobs);
      }
      
      public function get primeJobs() : Array
      {
         return this._jobs.map(function(param1:Array, ... rest):int
         {
            return param1[0];
         });
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         var item:PetDictionaryDataItem = param1;
         return this._jobs.every(function(param1:Array, ... rest):Boolean
         {
            var jobGroup:Array = param1;
            var _:Array = rest;
            return jobGroup.some(function(param1:int, ... rest):Boolean
            {
               return item.hasJob(param1);
            });
         });
      }
      
      override public function loadIcon(param1:GComponent) : void
      {
         Pcv4Util.setJobIcon(param1,this.primeJobs,[]);
      }
      
      override public function get iconly() : Boolean
      {
         return true;
      }
   }
}

