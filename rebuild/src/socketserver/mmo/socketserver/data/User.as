package mmo.socketserver.data
{
   public class User
   {
      
      private var isSpec:Boolean;
      
      private var name:String;
      
      private var id:int;
      
      private var mtype:int;
      
      private var pId:int;
      
      private var variables:Array;
      
      private var isMod:Boolean;
      
      public function User(param1:int, param2:String)
      {
         super();
         this.id = param1;
         this.name = param2;
         this.variables = [];
         this.isSpec = false;
         this.isMod = false;
      }
      
      public function getName() : String
      {
         return this.name;
      }
      
      public function setModerator(param1:Boolean) : void
      {
         this.isMod = param1;
      }
      
      public function getVariables() : Array
      {
         return this.variables;
      }
      
      public function getId() : int
      {
         return this.id;
      }
      
      public function getPlayerId() : int
      {
         return this.pId;
      }
      
      public function setPlayerId(param1:int) : void
      {
         this.pId = param1;
      }
      
      public function setIsSpectator(param1:Boolean) : void
      {
         this.isSpec = param1;
      }
      
      public function isSpectator() : Boolean
      {
         return this.isSpec;
      }
      
      public function clearVariables() : void
      {
         this.variables = [];
      }
      
      public function getMemberType() : int
      {
         return this.mtype;
      }
      
      public function getVariable(param1:String) : *
      {
         return this.variables[param1];
      }
      
      public function setVariables(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:* = undefined;
         for(_loc2_ in param1)
         {
            _loc3_ = param1[_loc2_];
            if(_loc3_ != null)
            {
               this.variables[_loc2_] = _loc3_;
            }
            else
            {
               delete this.variables[_loc2_];
            }
         }
      }
      
      public function setCustomPropertyByVars() : void
      {
         var _loc1_:int = new int(this.getVariable("mtype"));
         this.setMemberType(_loc1_);
      }
      
      public function isModerator() : Boolean
      {
         return this.isMod;
      }
      
      public function setMemberType(param1:int) : void
      {
         this.mtype = param1;
      }
   }
}

