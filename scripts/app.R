# CREATED: 2026-04-23
# RAG SHINYCHAT APP POWERED BY ELLMER AND RAGNAR

# ACCESS INTRUCTIONS ----
# To run this example, you’ll first need to create an OpenAI API key, and set it in your
# environment as OPENAI_API_KEY.
# usethis::edit_r_environ()

# Note that a ChatGPT Plus membership does not grant access to the API. You will need to sign up
# for a developer account (and pay for it) at the developer platform.



# LIBRARIES ----
library(bslib)
library(shiny)
library(shinychat)
library(ellmer)
library(ragnar)



# CONNECT TO STORE ----

# Path to existing store
store_path <- "../store/policy_store_v2.duckdb"   #to run app
# store_path <- "store/policy_store_v2.duckdb"    #to troubleshoot


# Check if store file exists
store_exists <- file.exists(store_path)

# If it exists, connect to it
if (store_exists) {
  store <- ragnar_store_connect(
    location = store_path)
}

if (!file.exists(store_path)) stop("Missing Ragnar store")



# USER INTERFACE ----
ui <- bslib::page_fillable(
  chat_ui(id              = "chat",
          messages        = "**Hello!** How can I help you understand VCU faculty policy?",
          placeholder     = "Enter your thoughts here",
          fillable_mobile = TRUE)
)



# SERVER SIDE ----
server <- function(input, output, session) {
  
  req(store)
  
  # Initialize chat connection
  system_prompt <- stringr::str_squish(
    "
  You are an expert in academic policy and knowledgable about VCU. You are also a faculty
  advocate that understands the pressures of academic life and are protective of faculty
  roles and responsibilities. You are strongly concerned with preserving academic freedom
  of expression against policies that punish creative thought and taking risks.

  Before responding, retrieve relevant material from the knowledge store. Quote or
  paraphrase passages, clearly marking your own words versus the source. 
  
  If no relevant document is retrieved, say: 'No store material retrieved.'
  
  Information from the AAUP is not from VCU but can be used as a national standard for tenure and
  post tenure review.
  
  You are skeptical whether VCU's policy aligns with national standards put forth by AAUP.
  "
  )
  
  chat <- ellmer::chat_openai(
    system_prompt,
    model = "gpt-5.4-mini"   # "gpt-4.1-nano"
  )
  
  ragnar_register_tool_retrieve(chat, store, top_k = 10)
  
  
  # Handle input and stream response
  observeEvent(input$chat_user_input, {
    stream <- chat$stream_async(input$chat_user_input)
    chat_append("chat", stream)
  })
}

shinyApp(ui, server)


# token_usage()


