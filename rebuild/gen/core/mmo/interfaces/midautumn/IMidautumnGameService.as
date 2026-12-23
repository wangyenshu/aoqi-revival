// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.midautumn
{
   import mmo.interfaces.IInitService;
   
   public interface IMidautumnGameService extends IInitService
   {
      
      function get state() : int;
      
      function get joined() : Boolean;
      
      function get group() : int;
      
      function get rule() : int;
      
      function get room() : String;
      
      function get startTime() : Number;
      
      function get overTime() : Number;
      
      function joinGame() : void;
   }
}

