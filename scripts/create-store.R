# CREATED: 2026-04-23
# INITIALIZE A RAG STORE FOR FACULTY POLICY APP


# SET API KEY ----
usethis::edit_r_environ()


# LIBRARIES ----
library(ragnar)
library(ellmer)



# PARAMETERS ----
store_path <- "store/policy_store_v2.duckdb"



# IF STORE EXISTS ----
store <- ragnar_store_connect(
  location = store_path)



# CREATE THE STORE ----
# Run once
store <- ragnar_store_create(
  location = store_path,
  embed = \(x) ragnar::embed_openai(x,
                                    # api_key = api_key,
                                    model = "text-embedding-3-small")
)



# INGEST, CHUNK, AND EMBED DOCUMENTS
pdf_dir <- "data"
pdf_files <- list.files(pdf_dir, pattern = "\\.pdf$", full.names = TRUE)

for (pdf in pdf_files) {
  message("ingesting: ", pdf)
  chunks <- pdf |> read_as_markdown() |> markdown_chunk()
  ragnar_store_insert(store, chunks)
}

ragnar_store_build_index(store)



# TEST AND INSPECT CHUNKS IN STORE ----
ragnar_store_inspect(store)
dplyr::tbl(store@con, "chunks")
dplyr::tbl(store@con, "documents")



# BASIC RETRIEVAL TEST ----

text <- "How does VCU protect academic freedom?"


system_prompt <- stringr::str_squish(
  "
  You are an expert in academic policy and knowledgable about VCU. You are concise.

  Before responding, retrieve relevant material from the knowledge store. Quote or
  paraphrase passages, clearly marking your own words versus the source. 
  
  Information from the AAUP is not from VCU but can be used as a national standard for tenure.
  "
)
chat <- ellmer::chat_openai(
  system_prompt,
  model = "gpt-4.1-nano"
)

ragnar_register_tool_retrieve(chat, store, top_k = 10)

chat$chat(text)


# token_usage()
