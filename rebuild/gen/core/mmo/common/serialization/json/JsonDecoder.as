// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.serialization.json
{
   public class JsonDecoder
   {
      
      private var value:*;
      
      private var tokenizer:JsonTokenizer;
      
      private var token:JsonToken;
      
      public function JsonDecoder(param1:String)
      {
         super();
         this.tokenizer = new JsonTokenizer(param1);
         this.nextToken();
         this.value = this.parseValue();
      }
      
      public function getValue() : *
      {
         return this.value;
      }
      
      private function nextToken() : JsonToken
      {
         return this.token = this.tokenizer.getNextToken();
      }
      
      private function parseArray() : Array
      {
         var _loc1_:Array = new Array();
         this.nextToken();
         if(this.token.type == JsonTokenType.RIGHT_BRACKET)
         {
            return _loc1_;
         }
         while(true)
         {
            _loc1_.push(this.parseValue());
            this.nextToken();
            if(this.token.type == JsonTokenType.RIGHT_BRACKET)
            {
               return _loc1_;
            }
            if(this.token.type == JsonTokenType.COMMA)
            {
               this.nextToken();
            }
            else
            {
               this.tokenizer.parseError("Expecting ] or , but found " + this.token.value);
            }
         }
         return null;
      }
      
      private function parseObject() : Object
      {
         var _loc2_:String = null;
         var _loc1_:Object = new Object();
         this.nextToken();
         if(this.token.type == JsonTokenType.RIGHT_BRACE)
         {
            return _loc1_;
         }
         while(true)
         {
            if(this.token.type == JsonTokenType.STRING)
            {
               _loc2_ = String(this.token.value);
               this.nextToken();
               if(this.token.type == JsonTokenType.COLON)
               {
                  this.nextToken();
                  _loc1_[_loc2_] = this.parseValue();
                  this.nextToken();
                  if(this.token.type == JsonTokenType.RIGHT_BRACE)
                  {
                     return _loc1_;
                  }
                  if(this.token.type == JsonTokenType.COMMA)
                  {
                     this.nextToken();
                  }
                  else
                  {
                     this.tokenizer.parseError("Expecting } or , but found " + this.token.value);
                  }
               }
               else
               {
                  this.tokenizer.parseError("Expecting : but found " + this.token.value);
               }
            }
            else
            {
               this.tokenizer.parseError("Expecting string but found " + this.token.value);
            }
         }
         return null;
      }
      
      private function parseValue() : Object
      {
         switch(this.token.type)
         {
            case JsonTokenType.LEFT_BRACE:
               return this.parseObject();
            case JsonTokenType.LEFT_BRACKET:
               return this.parseArray();
            case JsonTokenType.STRING:
            case JsonTokenType.NUMBER:
            case JsonTokenType.TRUE:
            case JsonTokenType.FALSE:
            case JsonTokenType.NULL:
               return this.token.value;
            default:
               this.tokenizer.parseError("Unexpected " + this.token.value);
               return null;
         }
      }
   }
}

