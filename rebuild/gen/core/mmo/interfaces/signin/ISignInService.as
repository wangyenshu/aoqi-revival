// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.signin
{
   import mmo.interfaces.IService;
   
   public interface ISignInService extends IService
   {
      
      function get bSignedToday() : Boolean;
      
      function get signConut() : int;
      
      function sign() : void;
      
      function showGift(param1:int) : void;
      
      function showSignInBoard(param1:Number, param2:Number) : void;
   }
}

