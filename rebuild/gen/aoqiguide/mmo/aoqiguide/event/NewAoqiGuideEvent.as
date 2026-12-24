// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.event
{
   import flash.events.Event;
   
   public class NewAoqiGuideEvent extends Event
   {
      
      public static const REFRESH_MAIN_PANEL:String = "REFRESH_MAIN_PANEL";
      
      private var _params:Object;
      
      public function NewAoqiGuideEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

