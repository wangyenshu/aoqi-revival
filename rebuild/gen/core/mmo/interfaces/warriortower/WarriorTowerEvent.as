// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.warriortower
{
   import flash.events.Event;
   
   public class WarriorTowerEvent extends Event
   {
      
      public static const PASS_LAYER:String = "pass_layer";
      
      public static const ENTER_LAYER:String = "enter_layer";
      
      public static const OPEN_MAINPANEL:String = "open_mainpanel";
      
      public static const INIT_PET:String = "init_pet";
      
      public static const OPEN_EXIT:String = "open_exit";
      
      public static const OPEN_MAINPANEL_2:String = "open_mainpanel_2";
      
      public var params:Object;
      
      public function WarriorTowerEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

