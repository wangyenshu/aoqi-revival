// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.logic
{
   public class Pcv4StrLogicPack extends Pcv4Logics
   {
      
      public function Pcv4StrLogicPack(param1:Boolean, param2:Array)
      {
         super(param1,param2);
      }
      
      public static function createByStr(param1:String) : Pcv4StrLogicPack
      {
         var str:String = param1;
         if(str.indexOf("#") != -1)
         {
            return new Pcv4StrLogicPack(true,str.split("#").map(function(param1:String, ... rest):IPcv4Logic
            {
               return Pcv4StrLogicPack.createByStr(param1);
            }));
         }
         return new Pcv4StrLogicPack(false,str.split("|").map(function(param1:String, ... rest):IPcv4Logic
         {
            return Pcv4StrLogicFactory.getById(param1);
         }));
      }
   }
}

