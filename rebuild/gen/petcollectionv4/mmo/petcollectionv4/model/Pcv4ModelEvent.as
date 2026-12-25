// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.model
{
   import flash.events.Event;
   
   public class Pcv4ModelEvent extends Event
   {
      
      protected static var sCounter:int = 0;
      
      public static const RACE_IDS_HAVING_CHANGED:String = String(sCounter++);
      
      protected var _params:Object;
      
      public function Pcv4ModelEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      internal function setParam(param1:String, param2:*) : void
      {
         if(this._params == null)
         {
            return;
         }
         this._params[param1] = param2;
      }
      
      public function getParam(param1:String) : *
      {
         if(this._params == null)
         {
            return null;
         }
         return this._params[param1];
      }
   }
}

