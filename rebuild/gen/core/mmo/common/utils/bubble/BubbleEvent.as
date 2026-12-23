// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.bubble
{
   import flash.events.Event;
   
   public class BubbleEvent extends Event
   {
      
      public static const ON_BUBBLE_END:String = "ON_BUBBLE_END";
      
      public var params:Object;
      
      public function BubbleEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new BubbleEvent(this.type,this.params);
      }
   }
}

