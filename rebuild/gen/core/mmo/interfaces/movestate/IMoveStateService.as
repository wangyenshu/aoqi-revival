// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.movestate
{
   import mmo.interfaces.IInitService;
   
   public interface IMoveStateService extends IInitService
   {
      
      function setMovingState(param1:String, param2:int = -1, param3:Number = 1) : void;
      
      function walk() : void;
      
      function fly() : void;
      
      function ride(param1:int) : void;
      
      function unRide() : void;
   }
}

