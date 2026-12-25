// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.logic
{
   import flash.utils.getDefinitionByName;
   import mmo.petcollectionv4.logic.contents.Pcv4LogicAttribute;
   import mmo.petcollectionv4.logic.contents.Pcv4LogicEntry;
   import mmo.petcollectionv4.logic.contents.Pcv4LogicGender;
   import mmo.petcollectionv4.logic.contents.Pcv4LogicJob;
   import mmo.petcollectionv4.logic.contents.Pcv4LogicPass;
   import mmo.petcollectionv4.logic.contents.Pcv4LogicSign;
   import mmo.petcollectionv4.update.Pcv4PsychicsConfig;
   
   public class Pcv4StrLogicFactory
   {
      
      private static const MAP:Object = {
         "Attribute":Pcv4LogicAttribute,
         "Entry":Pcv4LogicEntry,
         "Job":Pcv4LogicJob,
         "Gender":Pcv4LogicGender,
         "Sign":Pcv4LogicSign
      };
      
      public function Pcv4StrLogicFactory()
      {
         super();
      }
      
      public static function getById(param1:String) : IPcv4Logic
      {
         return generate(Pcv4PsychicsConfig.LOGICS[param1]);
      }
      
      private static function generate(param1:Object) : IPcv4Logic
      {
         if(!param1)
         {
            return new Pcv4LogicPass();
         }
         if(!MAP.hasOwnProperty(param1["type"]))
         {
            throw new Error("TYPE: " + param1["type"] + " has not been implemented");
         }
         var _loc2_:Class = MAP[param1["type"]];
         return new _loc2_(param1["params"]);
      }
   }
}

