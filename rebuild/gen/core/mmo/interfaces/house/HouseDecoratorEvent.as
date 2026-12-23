// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   import flash.events.Event;
   
   public class HouseDecoratorEvent extends Event
   {
      
      public static const onPreDecorated:String = "onPreDecorated";
      
      public static const onDecorated:String = "onDecorated";
      
      public static const onSaved:String = "onSaved";
      
      public static const resetHouse:String = "resetHouse";
      
      public static const onResetHouse:String = "onResetHouse";
      
      public var params:Object;
      
      public function HouseDecoratorEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         this.params = param2;
         super(param1,param3,param4);
      }
   }
}

