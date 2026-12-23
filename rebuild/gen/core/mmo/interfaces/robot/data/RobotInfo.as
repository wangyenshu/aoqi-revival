// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.robot.data
{
   import mmo.region.Translator;
   
   public class RobotInfo
   {
      
      public var id:int;
      
      public var name:String;
      
      public var clothes:String;
      
      public var type:int;
      
      public var getWay:String;
      
      public function RobotInfo(param1:int, param2:String, param3:String, param4:int = 1, param5:String = "")
      {
         super();
         this.id = param1;
         this.name = Translator.translate(param2);
         this.clothes = param3;
         this.type = param4;
         this.getWay = param5;
      }
   }
}

