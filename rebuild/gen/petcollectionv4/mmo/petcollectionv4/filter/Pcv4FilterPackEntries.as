// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter
{
   import mmo.petcollectionv4.filter.checker.BehalfCheckerWithLogic;
   import mmo.petcollectionv4.filter.group.IPcv4PetFilterGroup;
   import mmo.petcollectionv4.logic.IPcv4Logic;
   
   public class Pcv4FilterPackEntries extends Pcv4FilterPack
   {
      
      public function Pcv4FilterPackEntries()
      {
         super();
      }
      
      override public function addGroups(param1:Array, param2:Class) : Pcv4FilterPack
      {
         var stableArr:Array = param1;
         var cls:Class = param2;
         stableArr.forEach(function(param1:Object, ... rest):void
         {
            pushLogic(new cls(param1));
         });
         return this;
      }
      
      override public function output(param1:*) : Boolean
      {
         var orAccepted:Boolean;
         var andAccepted:Boolean;
         var allOr:Array = null;
         var allAnd:Array = null;
         var input:* = param1;
         allOr = [];
         allAnd = [];
         logics.forEach(function(param1:IPcv4PetFilterGroup, ... rest):void
         {
            var group:IPcv4PetFilterGroup = param1;
            var _:Array = rest;
            group.getCheckers().forEach(function(param1:BehalfCheckerWithLogic, ... rest):void
            {
               if(param1.using())
               {
                  if(param1.isLogicOr())
                  {
                     allOr.push(param1);
                  }
                  else
                  {
                     allAnd.push(param1);
                  }
               }
            });
         });
         orAccepted = allOr.length == 0 || allOr.some(function(param1:IPcv4Logic, ... rest):Boolean
         {
            return param1.output(input);
         });
         andAccepted = allAnd.length == 0 || allAnd.every(function(param1:IPcv4Logic, ... rest):Boolean
         {
            return param1.output(input);
         });
         return orAccepted && andAccepted;
      }
   }
}

